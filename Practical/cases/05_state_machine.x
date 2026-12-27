# cases/05_state_machine.x — 状态机：match/case + 类模式 + guard
class State:
    def __init__(self, name):
        self.name = name

class Event:
    def __init__(self, kind, value=0):
        self.kind = kind
        self.value = value

IDLE = State("idle")
RUNNING = State("running")
DONE = State("done")

def transition(state, ev):
    match (state.name, ev.kind):
        case ("idle", "start"):
            return RUNNING
        case ("running", "tick") if ev.value >= 3:
            return DONE
        case ("running", "tick"):
            return state
        case ("running", "reset"):
            return IDLE
        case (_, "abort"):
            return IDLE
        case _:
            return state

s = IDLE
s = transition(s, Event("start"))
assert s.name == "running"
s = transition(s, Event("tick", 1))
assert s.name == "running"
s = transition(s, Event("tick", 3))
assert s.name == "done"
s = transition(s, Event("start"))
assert s.name == "done"   # done 不接受 start
s = transition(s, Event("abort"))
assert s.name == "idle"
print("05_state_machine OK")
