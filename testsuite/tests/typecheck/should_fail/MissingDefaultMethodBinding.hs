{-# LANGUAGE DefaultSignatures #-} 

module MissingDefaultMethodBinding where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
  meth :: a
  default meth :: Num a => a
