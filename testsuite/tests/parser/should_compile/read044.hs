-- test case from #1091
import Data.Bool (Bool(False, True))
import System.IO (putStrLn)
main =
          case True of {- | -}
            True  -> putStrLn "Hello World\n"
            False {- | -} -> putStrLn "Goodbye Cruel World\n"
