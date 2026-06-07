
@RootComponent
final class MyRootComponent {

    @Provide(just: LoggerImpl())
    var logger: Logger

    func createSecondComponent() -> MySecondComponent {
        MySecondComponent(parent: self)
    }
}

final class LoggerImpl: Logger {
    func logDebug(scope: String, _ message: String) {
        print("[\(scope)] - \(message)")
    }
}
