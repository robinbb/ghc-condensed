{-# LANGUAGE TypeApplications #-}

module T11355 where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo = const @_ @((forall a. a) -> forall a. a) () (id @(forall a. a))
