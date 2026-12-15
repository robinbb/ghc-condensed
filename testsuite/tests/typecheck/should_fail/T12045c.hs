{-# LANGUAGE TypeApplications, GADTs
             , TypeFamilies #-}

module T12045c where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Kind

type family F a where
  F @Type _ = Bool
  F @(Type -> Type) _ = Char
