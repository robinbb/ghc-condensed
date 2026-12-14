{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Unsafe #-}
{-# OPTIONS_GHC -Wsafe #-}
{-# OPTIONS_GHC -Wunsafe #-}
{-# OPTIONS_GHC -fenable-rewrite-rules #-}

-- | Trivial Safe Module
module SafeWarn01 where

import Prelude (fromInteger)

import Data.Int (Int)

g :: Int
g = 1

