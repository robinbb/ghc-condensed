{-# LANGUAGE ConstraintKinds, TypeFamilies,
     UndecidableInstances #-}
module T5515 where


import Prelude  -- prelude-imports: no dump; list the names by hand

class ctx (Arg ctx) => Bome ctx where 
  type BArg ctx
instance ctx a => Bome ctx where 
  type BArg ctx = a

class C f a
class C f (Arg f) => Some f where 
  type Arg f
instance C f a => Some f where 
  type Arg f = a


