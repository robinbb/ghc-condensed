{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE TypeFamilies #-}
module T16356_Fail3 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

class C a where
  type T1 a
  type T1 @Type a = a
