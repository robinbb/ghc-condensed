module T2534 where

import Data.List (foldr)
import Control.Monad (Monad((>>=)))

foo = foldr (>>=) [] []
