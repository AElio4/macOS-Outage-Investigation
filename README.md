# Always-On Mac Server

My Mac mini runs browser automation and a local AI model around the clock, so it has to stay on when I'm not there. If the browser quits, the session logs out or the power goes out, it gets itself running again with nobody at the keyboard.

<img src="screenshots/02-recovery-logs.png" alt="Recovery log showing the automatic restart and the browser reopening" width="700">

*The recovery log from my log-out test. At 7:44 PM the Mac noticed that nobody was logged in and restarted itself. The browser was back 24 seconds later.*

## How It Stays On

| If this happens | The Mac does this | How I tested it |
|---|---|---|
| Browser quits | Reopens within a minute | Quitting it |
| Session is logged out | Machine restarts itself | Logging out and walking away |
| Power cut | Starts up when power returns | Unplugging it |

The restart script runs as root, so it has limits. It needs two checks in a row before it acts, and it won't restart more than once an hour.

## The Outage Behind It

I built this after the mini dropped offline for two days while I was out of town. My first suspects were sleep, a power cut, a restart and a browser crash. The logs ruled out all four: the machine had been up for 13 days. What had ended was my login session.

<img src="screenshots/01-login-history.png" alt="Login history showing the session that ended and the next login" width="900">

The system log gave the reason, `WindowServerExited`. WindowServer draws everything on a Mac's screen, and when it exits, macOS ends the whole session. A crash report from the same second explained why it exited:

```
namespace: WATCHDOG
details:   unresponsive work processor(s): WindowServer main thread
           40 seconds since last successful checkin
```

The display process froze for 40 seconds, the system's watchdog killed it, and every app closed with it. The Mac then sat at the login window for almost 51 hours.

I never found out why it froze, because it was the only report of its kind. So I built the recovery to work whatever the cause. The same kind of log-out now fixes itself in about 7 minutes.

## The Key Decision

The AI model worked from Terminal but wouldn't start from its background job, because macOS was blocking that job from the external drive. The common fix is to give `bash` Full Disk Access, which would let every script it runs read everything.

I used a tiny launcher app instead. Its only job is to start the model, so macOS could grant access to that one app.

<img src="screenshots/03-narrow-permission-prompt.png" alt="macOS asking to let one app access files on a removable volume" width="260">

## What I Learned

* **Collect evidence before fixing.** My early theory was an idle log-out setting. Changing it would have left the real problem in place.
* **"It's running" isn't a test result.** One restart test looked fine until the log showed my script hadn't been the one to reopen the browser. I fixed that and tested again.
* **Recovery matters as much as prevention.** I can't stop every freeze, but one no longer costs me two days.

## What's Next

Send the recovery logs to my Wazuh SIEM and alert on unexpected restarts.

## Under the Hood

[`scripts/`](scripts/) has the browser and screen-lock scripts, [`launchd/`](launchd/) has the background jobs, and [`app/`](app/) has the launcher's source.

---

<sub>I used AI assistance (Claude) to guide the investigation and write the scripts. I ran every command, made the security decisions and did the testing.</sub>
