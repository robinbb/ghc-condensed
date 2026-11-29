{-# LANGUAGE GADTs #-}

module T7053 where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- No standalone kind signature or return kind annotation.
-- We are testing that GHC does not panic without either of those.
data TypeRep (a :: k) where
   TyApp   :: TypeRep a -> TypeRep b -> TypeRep (a b)

