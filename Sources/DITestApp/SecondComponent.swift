
@Component
final class MySecondComponent {

    @Provide(injected: SomeRequester.self)
    var someRequester: SomeRequester

}

protocol Logger {
    func logDebug(scope: String, _ message: String)
}

class SomeRequester {

    @Inject
    init(logger: Logger) {
        self.logger = logger
    }

    func work() {
        logger.logDebug(scope: "SomeRequester", "onWork")
    }

    private let logger: Logger
}
