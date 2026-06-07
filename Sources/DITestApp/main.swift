
// DITestApp main.swift

let rootComponent = MyRootComponent()
let secondComponent = rootComponent.createSecondComponent()

let requester = secondComponent.someRequester

requester.work()
