module ShouldCompile where

import Prelude (Num)

data A 
  = A 
  | {-| comment for B -} forall a. B a a 
  | forall a. Num a => C a {-^ comment for C -}
