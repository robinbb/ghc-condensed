{-# LANGUAGE TypeFamilies #-}

module T11450 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C x where
  type T x

instance C (Either a b) where
  type T (Either b a) = b -> a
