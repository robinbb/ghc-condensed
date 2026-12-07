{-# LANGUAGE GADTs #-}

module ShouldSucceed3 where 


import Prelude  -- prelude-imports: no dump; list the names by hand

data T a where 
  C :: T b -> b -> T Int 
  D :: T Bool 

-- Tests scoped annotations 
foo :: T a -> a -> a 
foo (C y (x::b)) (z::a) = z + 1 
foo _ _ = error "foo: unexpected arguments"

