{-# LANGUAGE DefaultSignatures #-}
module WildcardInDefaultSignature where


import Prelude  -- prelude-imports: no dump; list the names by hand

class C a where
  f :: a
  default f :: _
