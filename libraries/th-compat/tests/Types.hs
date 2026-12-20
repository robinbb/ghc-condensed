{-# LANGUAGE CPP #-}
{-# LANGUAGE MagicHash #-}
{-# LANGUAGE TemplateHaskell #-}

{-# LANGUAGE UnliftedNewtypes #-}
module Types (Foo(..)) where

import Data.Eq (Eq)
import Text.Show (Show)

import Language.Haskell.TH.Syntax hiding (newName)

import GHC.Exts (Int#)
import Language.Haskell.TH.Syntax.Compat

data Foo = MkFoo deriving (Eq, Show)

-- An example of how to use liftTypedFromUntypedSplice to minimize the amount
-- of CPP one has to use when manually defining `liftTyped` in `Lift` instance.
-- This example is contrived, since you could just as well derive this
-- particular `Lift` instance, but the same template will carry over to `Lift`
-- instances that cannot be derived.
instance Lift Foo where
  lift MkFoo = [| MkFoo |]
  liftTyped = liftTypedFromUntypedSplice

newtype UN = MkUN Int#

-- An example of how to use unsafeSpliceCoerce to manually define liftTyped
-- for an unlifted type in a backwards-compatible way. This example is
-- contrived, since you could just as well derive this particular `Lift`
-- instance, but the same template will carry over to `Lift` instances that
-- cannot be derived.
instance Lift UN where
  lift (MkUN i#) = [| MkUN i# |]
  liftTyped x = unsafeSpliceCoerce (lift x)
