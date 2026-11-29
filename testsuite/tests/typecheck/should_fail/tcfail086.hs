{-# LANGUAGE ExistentialQuantification #-}

-- !!! Check that we can't derive instances of existential types
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Ex = forall a. Ex [a] deriving( Eq )

