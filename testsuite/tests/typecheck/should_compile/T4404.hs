{-# LANGUAGE RecordWildCards #-}
{-# OPTIONS_GHC -Wno-unused-record-wildcards #-}

module TT where

import Data.Int (Int)

data T = T {t1, t2 :: Int}

f :: T -> Int
f d = x
    where T {t1 = x, ..} = d

g :: T -> Int
g (T {t1 = x, ..}) = x
