{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TypeFamilies #-}
-- Test for no type indices

module T2888 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

class C w where 
  data D:: Type -> Type
