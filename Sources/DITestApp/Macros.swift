
@attached(member, names: named(init))
macro AutoInit() = #externalMacro(module: "HelloMacro", type: "AutoConstructorMacro")

@attached(member, names: named(init))
macro RootComponent() = #externalMacro(module: "HelloMacro", type: "ComponentMacro")

@attached(member, names: named(init), named(_parent))
macro Component() = #externalMacro(module: "HelloMacro", type: "ComponentMacro")

@attached(accessor)
@attached(peer, names: prefixed(_), prefixed(__))
macro Provide(just: @autoclosure () -> Any) = #externalMacro(module: "HelloMacro", type: "ProvideMacro")

@attached(accessor)
@attached(peer, names: prefixed(_), prefixed(__))
macro Provide(injected: Any.Type) = #externalMacro(module: "HelloMacro", type: "ProvideMacro")

@attached(peer)
macro Inject() = #externalMacro(module: "HelloMacro", type: "DummyMacro")
