{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Trustworthy #-}
{-# OPTIONS_GHC -fenable-rewrite-rules #-}
{-# OPTIONS_GHC -Wsafe #-}
{-# OPTIONS_GHC -Wunsafe #-}

-- | Unsafe as uses RULES
module UnsafeWarn07 where

import Prelude

{-# RULES "f" f = undefined #-}
{-# NOINLINE [1] f #-}
f :: Int
f = 1

