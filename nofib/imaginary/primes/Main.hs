
import Prelude
import Control.Monad (forM_)
import System.Environment
import qualified Data.List.NonEmpty as NE

isdivs :: Int  -> Int -> Bool
isdivs n x = mod x n /= 0

the_filter :: [Int] -> [Int]
the_filter (n:ns) = filter (isdivs n) ns
the_filter _ = error "the_filter: unexpected argument"

prime :: Int -> Int
prime n = map (maybe (error "head: empty list") NE.head . NE.nonEmpty) (iterate the_filter [2..n*n]) !! n

main = forM_ [1..100] $ const $ do
        [arg] <- getArgs
        print $ prime (read arg)
