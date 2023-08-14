title: My CLI task management workflow
date: 2023-08-01
tags: projects

# My CLI task management workflow
While studying at the university I have to carefully manage my time between homework, studying and
hobby side projects. In the post I describe the tools that I use as well as provide a way these
utilities can ineteract together.

## Tools
To help me remember and prioritize according to the deadlines tasks I use 
[Taskwarrior](https://taskwarrior.org/) on my linux desktop and
[Foreground](https://github.com/bgregos/foreground) on my Android phone. To sync between the devices
you can use a self-hosted taskserver. To setup a taskd server refer to
[the archwiki article](https://wiki.archlinux.org/title/Taskd) about the topic.
To track time spent on each task I use [Timewarrior](https://timewarrior.net).
And to control the time spent working on each task, I've coded a little [bash pomodoro
timer](scripts/bashpomo.sh) that controls a music player.
## Workflow
I usually add my home work tasks on the phone while I'm on a bus home. When I have internet
connection, I press the sync button in Foreground and the tasks are synced to the remote taskd
server I set up earlier. Then, when I'm working on my home PC, I type `task sync` and the tasks are
synced from the server. The tasks can be viewed with just `task` command. By default, they are
ordered by number called "urgency". Usually, it's a function of the time until the deadline, but it
can be modified to depend on the type of the task. 

Then I choose the most urgent task at the top of the list and run
`task start <id>`. I play my favourite lo-fi radio and start the pomodoro timer. When the music
stops, it means that I need to take a break. When I finish the task, I run `task stop <id>` to
stop timewarrior and `task done <id>` to mark the task done. `task sync` to synchronize the finished
task to remote server and sync on the phone to pull the changes.
