{-# LANGUAGE Haskell2010 #-}
module Bug952 where

import GHC.Records (getField)

import Prelude

-- | See 'case', 'of', '--' compared to 'Q.case', 'Q.of', 'Q.--'
foo :: ()
foo = ()
