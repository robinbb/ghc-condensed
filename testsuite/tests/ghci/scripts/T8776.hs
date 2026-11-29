{-# LANGUAGE PatternSynonyms, GADTs #-}
import Data.Eq (Eq)
import Data.Int (Int)
import Prelude (Num)
data A x y = (Num x, Eq y) => B

data R = R{ rX :: Int }

pattern P = B
