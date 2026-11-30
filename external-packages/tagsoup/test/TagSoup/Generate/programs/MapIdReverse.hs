

import Data.Eq ((==))
import Control.Monad (fail, (>>=))
import Prelude (fromInteger, fromRational, negate)
import Data.List (head, length, lookup, map, maximum, replicate, unlines,
                  unwords, (++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Either (Either(Left, Right))
import Data.Tuple (fst)
import Data.Function (($), (.))
import Control.Monad (Monad((>>)))
import Data.String (String)
import System.IO (IO, print, putStr, putStrLn)
import Prelude (Num((+), (-)))
main xs = map id (reverse xs)

reverse = foldl (flip (:)) []

map f xs = case xs of
    [] -> []
    y:ys -> f y : map f ys

id x = x

flip f x y = f y x

foldl f z list = case list of
    []     -> z
    (x:xs) -> foldl f (f z x) xs

