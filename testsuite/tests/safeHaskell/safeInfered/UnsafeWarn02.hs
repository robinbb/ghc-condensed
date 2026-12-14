{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wsafe #-}
{-# OPTIONS_GHC -Wunsafe #-}

{-# LANGUAGE TemplateHaskell #-}
-- | Unsafe as uses TH
module UnsafeWarn02 where

import Prelude (fromInteger)

import Data.Int (Int)

f :: Int
f = 1

