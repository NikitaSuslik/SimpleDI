


@AutoInit
class Person {
    let name: String
    let secondName: String
}

extension Person: CustomStringConvertible {
    var description: String {
        "Person: \(name) \(secondName)"
    }
}

//let person = Person(name: "Nikita", secondName: "Nikonov")

