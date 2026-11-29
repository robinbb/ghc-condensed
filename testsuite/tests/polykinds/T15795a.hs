{-# Language    GADTs            #-}

module T15795a where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Kind

data F :: forall (cat1 :: ob1). ob1 -> Type where
  Prod :: F (a :: u)
