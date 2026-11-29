{-# LANGUAGE Haskell2010 #-}
 {-# LANGUAGE TypeFamilies #-}

module T9167 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
   type F b
