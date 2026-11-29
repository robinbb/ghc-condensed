{-# LANGUAGE GADTs #-}

module ShouldFail2 where 

import Prelude  -- prelude-imports: no dump; list the names by hand

data T a where 
  C :: Int -> T Int 
  D :: Bool -> T Bool 

-- should fail because variable is wobbly 
foo (C x) = x 
foo (D b) = b 
