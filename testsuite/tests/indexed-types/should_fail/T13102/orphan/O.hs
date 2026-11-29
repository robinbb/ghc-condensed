{-# LANGUAGE TypeFamilies #-}

module O where

import Prelude  -- prelude-imports: no dump; list the names by hand

import F

type instance F Int = Bool
