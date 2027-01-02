class W:
    def __init__(self, wrappedValue=0, tag=""): self.wrappedValue = wrappedValue
class C:
    @W(tag="n") v = 7
