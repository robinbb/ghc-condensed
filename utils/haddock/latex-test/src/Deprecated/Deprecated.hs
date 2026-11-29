{-# LANGUAGE Haskell2010 #-}
module Deprecated where

import Prelude

-- | Docs for something deprecated
deprecated :: Int
deprecated = 1

{-# DEPRECATED deprecated "Don't use this" #-}
