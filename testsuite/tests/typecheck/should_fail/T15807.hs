{-# Language TypeApplications #-}
{-# Language GADTs            #-}

module T15807 where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Kind

data
  App :: forall (f :: k -> Type). k -> Type
  where
  MkApp :: f a -> App @f a
