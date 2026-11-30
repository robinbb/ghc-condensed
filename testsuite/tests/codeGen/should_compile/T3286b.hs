
{-# LANGUAGE GeneralizedNewtypeDeriving #-}

module T3286b (LogFloat) where

import Prelude (fromInteger)

import Data.Bool (otherwise, (&&))
import Data.Function ((.))
import Data.Eq (Eq((==)))
import Data.Ord (Ord)
import Text.Show (Show)
import Prelude (Double, Fractional(fromRational, (/)), Num((-)), error)

newtype LogFloat = LogFloat Double
    deriving (Eq, Ord, Num, Show)

instance Fractional LogFloat where
    (/) (LogFloat x) (LogFloat y)
        |    x == 1
          && y == 1 = error "(/)"
        | otherwise                = LogFloat (x-y)
    fromRational = LogFloat . fromRational

