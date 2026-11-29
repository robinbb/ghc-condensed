module LibFoo where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Paths_foo
getData = readFile =<< getDataFileName "hello.txt"

