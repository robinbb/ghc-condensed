import Data.Bool (Bool(False, True), (&&))
import Data.Function (($))
import System.IO (putStrLn)
import Prelude (error, seq)
f x = case x of
  x'@True  -> \y -> x' && y
  x''@False -> \y -> x'' && y

main = putStrLn $ f (error "Correct") `seq` "Error"
