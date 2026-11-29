{-# LANGUAGE TypeFamilies #-}

module HsBootFam_aux where

import Prelude  -- prelude-imports: no dump; list the names by hand

type family F a
type instance F Int = Char
