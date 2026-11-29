{-# LANGUAGE TypeFamilies, UndecidableInstances #-}

module T14066c where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family H a b where
  H a b = H b a

type X = H True Nothing  -- this should fail to kind-check.
                         -- if it's accepted, then we've inferred polymorphic recursion for H
