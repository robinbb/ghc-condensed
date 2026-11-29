module T6056 where
import Data.Maybe (Maybe)
import Data.Int (Int)
import T6056a

foo :: Int -> (Maybe Int, [Int])
foo x = smallerAndRest x [x]

