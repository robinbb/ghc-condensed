import Prelude  -- prelude-imports: no dump; list the names by hand
import Paths_foo

main = putStrLn =<< readFile =<< getDataFileName "hello.txt"

