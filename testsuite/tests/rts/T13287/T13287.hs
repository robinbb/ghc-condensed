import Prelude
import System.Environment (getArgs)

main :: IO ()
main = getArgs >>= print
