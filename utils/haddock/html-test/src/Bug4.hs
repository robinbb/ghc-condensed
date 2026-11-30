{-# LANGUAGE Haskell2010 #-}
module Bug4 where
import GHC.Records (getField)
import Prelude
-- | don't use apostrophe's in the wrong place's
foo :: Int
foo = undefined

