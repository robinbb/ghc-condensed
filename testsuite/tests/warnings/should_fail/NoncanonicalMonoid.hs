module NoncanonicalMonoid where

import Data.Int (Int)
import Data.Semigroup (Semigroup((<>)))
import Data.Monoid (Monoid(mappend, mempty))
import Prelude (Num(fromInteger, (+)))

-- (<>) through mappend, and a mappend other than (<>): both errors.
newtype S = S Int

instance Semigroup S where
  (<>) = mappend

instance Monoid S where
  S a `mappend` S b = S (a + b)
  mempty = S 0

-- (<>) through mappend, eta-expanded, prefix and infix: errors, since
-- the only mappend a Monoid instance may define is (<>) itself.
newtype P = P Int

instance Semigroup P where
  x <> y = mappend x y

instance Monoid P where
  mempty = P 0

newtype I = I Int

instance Semigroup I where
  x <> y = x `mappend` y

instance Monoid I where
  mempty = I 0

-- Canonical: accepted.
newtype C = C Int

instance Semigroup C where
  C a <> C b = C (a + b)

instance Monoid C where
  mappend = (<>)
  mempty = C 0
