{-# LANGUAGE GADTs, ConstraintKinds #-}
module T11821a where
import Prelude  -- prelude-imports: no dump; list the names by hand
import Data.Proxy
type SameKind (a :: k1) (b :: k2) = ('Proxy :: Proxy k1) ~ ('Proxy :: Proxy k2)
