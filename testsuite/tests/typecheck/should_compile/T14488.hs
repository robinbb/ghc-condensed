
module T14488 where

import Data.Functor (Functor, (<$>))
import Data.Eq (Eq)

type Lens' s a = forall f. Functor f => (a -> f a) -> s -> f s

data T a = MkT { _tfield :: Eq a => a }

tfield :: Eq a => Lens' (T a) a
tfield f t = (\x -> MkT x) <$> f (_tfield t)
