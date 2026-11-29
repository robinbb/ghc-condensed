{-# LANGUAGE PartialTypeSignatures #-}

module T11976 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type Lens s a = forall f. Functor f => (a -> f a) -> (s -> f s)

foo = undefined :: Lens _ _ _
