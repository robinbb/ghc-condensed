module T6056 where
import Prelude
import T6056a

foo :: Int -> (Maybe Int, [Int])
foo x = smallerAndRest x [x]

