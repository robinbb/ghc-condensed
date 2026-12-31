
module T5853 where
import Prelude hiding ((<$>))
import Data.Kind (Type)

type family Elem f :: Type
type family Subst f b :: Type

class (Subst fa (Elem fa) ~ fa) => F fa where
        (<$>) :: (Elem fa ~ a, Elem fb ~ b,
                  Subst fa b ~ fb, Subst fb a ~ fa) =>
                         (a -> b) -> (fa -> fb)

{-# RULES
 "map/map" forall f g xs. f <$> (g <$> xs) = (f . g) <$> xs
        #-}
