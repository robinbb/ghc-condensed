module T7007 where

import Prelude

infixr 5 ++   -- This unambiguously refers to the local definition

(++) :: Monoid a => a -> a -> a
(++) = mappend


