
@attached(member, names: named(init))
macro AutoInit() = #externalMacro(module: "HelloMacro", type: "AutoConstructorMacro")

@main
struct Main {

    static func main() {
        print("Measure!")
        
    }

}
