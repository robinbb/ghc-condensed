{-# LANGUAGE RoleAnnotations #-}
{-# LANGUAGE DeriveTraversable #-}

module DrvPhantom where
import Prelude

data NotAList a = Nil | NotCons (NotAList a)
  deriving (Functor, Foldable, Traversable)

type role NotAList phantom
