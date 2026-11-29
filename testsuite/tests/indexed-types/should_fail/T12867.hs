{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TypeFamilies #-}
{-# LANGUAGE ConstraintKinds #-}

module T12866 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind (Type)

type Test2 a = (Eq (TestM a))

class Test a where
    type TestM :: Type
