{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE ConstraintKinds #-}
{-# LANGUAGE QuantifiedConstraints #-}
{-# LANGUAGE UndecidableInstances #-}
module Bug1063 where

import GHC.Records (getField)

import Prelude

class    (c => d) => Implies c d
instance (c => d) => Implies c d
