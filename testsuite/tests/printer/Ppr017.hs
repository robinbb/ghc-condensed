{-# LANGUAGE PatternSynonyms #-}
module Imports( f, type (+), data Single ) where

import GHC.TypeLits

pattern Single x = [x]

f = undefined
