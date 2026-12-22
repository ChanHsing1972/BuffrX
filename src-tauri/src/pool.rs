//! A bounded pool for the media scheme handlers (Phase 3.6). A request used to start a thread of its own, so a scrub or a
//! Timeline seek that asks for many byte ranges started many threads at once. Here the requests queue behind a few workers.

use std::sync::{mpsc, Arc, Mutex, OnceLock};

type Job = Box<dyn FnOnce(bool) + Send + 'static>;

/// Four workers: enough that a seek and a thumbnail do not wait on each other, few enough that a scrub never starts a crowd.
const WORKERS: usize = 4;

static SENDER: OnceLock<mpsc::SyncSender<Job>> = OnceLock::new();

/// Runs `job` on one of the pool's workers, in arrival order, or rejects it immediately when the queue is full.
pub fn run(job: impl FnOnce(bool) + Send + 'static) {
    let sender = SENDER.get_or_init(|| {
        let (sender, receiver) = mpsc::sync_channel::<Job>(32);
        let receiver = Arc::new(Mutex::new(receiver));
        for _ in 0..WORKERS {
            let receiver = receiver.clone();
            std::thread::spawn(move || loop {
                // The lock is released as soon as a job is taken, so the other workers wait only for the hand-over.
                let next = match receiver.lock() {
                    Ok(guard) => guard.recv(),
                    Err(_) => break,
                };
                match next {
                    Ok(job) => job(true),
                    Err(_) => break,
                }
            });
        }
        sender
    });
    match sender.try_send(Box::new(job)) {
        Ok(()) => {},
        Err(mpsc::TrySendError::Full(job) | mpsc::TrySendError::Disconnected(job)) => job(false),
    }
}
