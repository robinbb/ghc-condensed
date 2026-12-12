
module T8555 where
import Data.Coerce

foo :: Coercible a b => b -> a
foo = coerce

bar :: (Coercible a b, Coercible b c) => b -> c -> a
bar _ c = coerce c
