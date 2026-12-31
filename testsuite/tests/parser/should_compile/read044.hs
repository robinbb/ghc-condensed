-- test case from #1091
import Prelude
main =
          case True of {- | -}
            True  -> putStrLn "Hello World\n"
            False {- | -} -> putStrLn "Goodbye Cruel World\n"
