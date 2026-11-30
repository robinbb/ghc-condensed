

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
main xs = map head xs

map f xs = case xs of
    [] -> []
    y:ys -> f y : map f ys

head x = case x of
    [] -> error "here"
    x:xs -> x

