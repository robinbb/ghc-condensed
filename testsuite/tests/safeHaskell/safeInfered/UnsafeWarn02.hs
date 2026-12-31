{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -Wsafe #-}
{-# OPTIONS_GHC -Wunsafe #-}

{-# LANGUAGE TemplateHaskell #-}
-- | Unsafe as uses TH
module UnsafeWarn02 where

import Prelude

f :: Int
f = 1

