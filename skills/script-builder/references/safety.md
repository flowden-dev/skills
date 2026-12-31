# Safety

For everything that touches servers, services, users, rights, firewalls or remote access. Most of these rules come from setups that broke without them.

- [Order](#order)
- [Remote access](#remote-access)
- [Rights](#rights)
- [Services](#services)
- [Second run](#second-run)
- [Way back](#way-back)

## Order

1. Check without changing anything.
2. Back up.
3. Create users, folders and services.
4. Install files and settings.
5. Set rights, once everything they name exists.
6. Start and check that it answers.
7. Open the new way in and test it.
8. Close the old way in.

Rights that come before the account or service they name fail, or lock out the script itself. Closing comes last, because everything before it may still need the old way in.

## Remote access

A mistake here means a server nobody can reach. For SSH, firewall, remote desktop, VPN, ban tools such as fail2ban, and accounts or keys used to sign in:

1. **Know the way in.** Read how the user is connected right now, for example from `SSH_CONNECTION`, and keep that address and port open.
2. **Name the emergency way** in the overview, such as the console of the provider, and ask whether it works. Without one, change nothing that could lock somebody out.
3. **Start a rescue timer** that restores the old state by itself after ten minutes. It must live outside of the script and survive a lost connection.
4. **Add the new way** while the old one still works. Check settings before they load, with `sshd -t`, `nft -c -f` or similar.
5. **Reload, do not restart**, so open connections stay.
6. **Ask the user to sign in from a second window** and keep the first one open. Buttons are "Works" and "Go back", with "Go back" selected.
7. **Only after the yes** close the old way and stop the timer.

```bash
systemd-run --unit=NAME-rescue --on-active=10min /bin/sh /root/NAME-rescue.sh
systemctl stop NAME-rescue.timer
```

```powershell
$action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument '-NoProfile -ExecutionPolicy Bypass -File "C:\Program Files\NAME\rescue.ps1"'
$trigger = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(10)
$null = Register-ScheduledTask -TaskName 'NAME rescue' -Action $action -Trigger $trigger -User 'SYSTEM' -RunLevel Highest -Force
Unregister-ScheduledTask -TaskName 'NAME rescue' -Confirm:$false
```

- Keep the rescue script where only administrators can write, because it runs with full rights.
- Test the rescue itself: let the time run out once on the test machine and sign in again the old way.
- Ban tools count the failed sign-ins of the user's own tests. Exempt the address in use or set the tool up last, and tell the user how to lift a ban.
- Never remove a key, user or rule before you know what still uses it. Other programs may sign in with it.
- Never switch off password sign-in while no key has been used successfully.
- Do not take "nobody used this yet" as proof of anything. On a fresh server nothing has been used.

## Rights

- Give a service its own account with only the rights it needs, not root or SYSTEM.
- Virtual service accounts of Windows, `NT SERVICE\Name`, exist only after the service exists. They have no password, and passing one gives error 1057.
- Create secret files closed, with `umask 077` or `install -m 600`, instead of closing them later.
- Never set rights on a whole tree without knowing what is in it, and never use 777 or Everyone.
- Test as the account that will use it. Root and administrators can read everything, so a test with them proves nothing.
- A program below the profile of a person cannot be read by a service account.

## Services

- Check that all needed settings are there before the first start. A service with missing settings starts again and again.
- Limit restarts: `StartLimitIntervalSec` and `StartLimitBurst` in systemd, failure actions in Windows.
- "Started" is not "works". Wait for the port, a health address or the first good line in the log, with a time limit. If it does not come, show the last lines of its log.
- Some commands answer before the work is done, such as a stop with a countdown or a backup in the background. Wait for the end state.
- Tell the user before you stop something that others use.

## Second run

- Look for the result, not for a note that a step ran.
- Never write a settings file new when only one value changes. Never reset ports, keys, users or rules that somebody changed since.
- Do not add the same line, rule or task twice.
- Do not stop when something is already as it should be.

## Way back

- Copy data and settings before the first change and check that the copy can be read. A database gets a dump.
- An update keeps the old version until the new one answers, then removes it. If it does not answer, the old one comes back by itself.
- Undo after an error takes back the current run only, so a failed update never removes a working installation. Remove takes back everything.
- Undo runs newest first and leaves data of the user alone. Remove a folder only when it is empty. Deleting data is a separate, dangerous choice.
- A lost SSH connection stops the script like a cancel. For long steps, such as a system upgrade, suggest to start it inside of `tmux` or `screen`.
- After a cancel, say what is already changed and how to go on or back.
