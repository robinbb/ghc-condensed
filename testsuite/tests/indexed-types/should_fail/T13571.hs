{-# LANGUAGE TypeFamilies #-}

module T13571 where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family F a = r where
    F a = a
