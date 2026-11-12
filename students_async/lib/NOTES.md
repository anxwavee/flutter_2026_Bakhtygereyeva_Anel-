## Level 1:

A,

C

fetchStudents 1

fetchStudents 2

B

fetchStudents 3

students 

students 

unhandled exception, NoConnectionException

### The prediction was a little bit off, irl it was:

A

C

fetchStudents 1

fetchStudents 2

fetchStudents 3

B

6 students

6 students

unhandled exception, NoConnectionException

Why: main() never waits; the timers come back later as events, after the first frame
With sleep() instead of await, the first frame was delayed — the loop was blocked, not waiting

## Level 2:
Unhandled Exception: setState() called after dispose(): _StudentsScreenState#7bd1d(lifecycle state: defunct, not mounted)

## Level 4:
With cancel(): Back at 7 → console stopped at "tick 7"
Without cancel(): setState() called after dispose(), and "tick 6 … tick 0" kept printing with no screen — a leak
Version A (StreamBuilder): Back at 7 → console stopped; StreamBuilder cancelled for me

## Level 5:
Unhandled Exception: Bad state: server rejected 6
The user saw a success