
import Prelude
import System.Environment
import System.IO

_main :: IO ()
_main = error "_main got called"

foo :: IO ()
foo = do putStrLn "This is foo"
         getArgs >>= print
         hFlush stdout
         error "foo"

