+++
title "Persistence UI"
+++

# Persistent system snapshots

Persistence snapshot indication light in the top right corner:

  * when green, system is currently synced to disk and even if you forcedly power off it will recover to current state (persistent)
  * when yellow, minor actions unsaved (like newly started application)
  * when red, major actions unsaved (like typing in new data).
  * when red-yellow stripes flowing, system is syncing to disk.
  * turning into yellow-green stripes and then becoming green when snapshot is committed.

Click indicator light to force snapshot.

Snapshot Manager - application to list snapshots, their integrity status (ok, some parts unrecoverable, critical parts unrecoverable - cannot be used for running), freezing and unfreezing snapshots - useful for post-mortem analysis f.ex.
Disk usage monitor displays amount of data taken up by snapshots and how much can be freed (all snapshots except two most recent and frozen ones).
