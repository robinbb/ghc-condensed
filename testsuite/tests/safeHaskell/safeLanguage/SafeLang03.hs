{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
{-# OPTIONS_GHC -fenable-rewrite-rules #-}

-- | Test SafeLanguage disables things
module SafeLang03 where

import Prelude (fromInteger)

import Data.Int (Int)
import Prelude (undefined)

{-# RULES "f" f = undefined #-}
f :: Int
f = 1

