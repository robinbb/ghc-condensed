{-# LANGUAGE TypeFamilies #-}

-- a duplicate export is an error: an associated type exported through
-- its class and on its own is not one (#2436)
module T2436( C(..), T(..), module T2436a, S(..) ) where

import Data.Int (Int)

import T2436a

class C a where
  data T a

instance C Int where
  data T Int = TInt Int

data instance S Int = SInt
