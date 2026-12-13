{-# LANGUAGE RecordWildCards #-}

module TT where

import Data.Int (Int)

-- The variables a record wildcard binds are never reported as unused
-- pattern variables (#4404); t3 is bound and unused in both matches, while
-- t2 keeps each wildcard used.
data T = T {t1, t2, t3 :: Int}

f :: T -> (Int, Int)
f d = (x, t2)
    where T {t1 = x, ..} = d

g :: T -> (Int, Int)
g (T {t1 = x, ..}) = (x, t2)
