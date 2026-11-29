{-# LANGUAGE RequiredTypeArguments, EmptyCase #-}
{-# OPTIONS -Wincomplete-patterns #-}

module T25004 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

f :: forall (xs :: Type) -> ()
f = \case {}
