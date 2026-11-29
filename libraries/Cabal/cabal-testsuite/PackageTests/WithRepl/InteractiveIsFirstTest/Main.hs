import Prelude  -- prelude-imports: no dump; list the names by hand
import System.Environment
import Control.Monad

main :: IO ()
main = putStrLn . unwords =<< getArgs
