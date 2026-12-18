{-# LANGUAGE CPP #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}
module Basement.Compat.Natural
    ( Natural
    , integerToNatural
    , naturalToInteger
    ) where
import Prelude (fromInteger)


import Numeric.Natural
import Prelude (Integer, abs, toInteger)


integerToNatural :: Integer -> Natural
integerToNatural i = fromInteger (abs i)

naturalToInteger :: Natural -> Integer
naturalToInteger n = toInteger n
