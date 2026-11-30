import Prelude (fromInteger)
import Data.List ((!!))
import System.IO (print)
repeat' :: x -> [x]
repeat' x = x : repeat' x

main = print (repeat' () !! 10 )
