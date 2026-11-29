{-# LANGUAGE TypeFamilies #-}

module Simple14 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T a = T (a~a)

