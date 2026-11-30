module T23982b where
  import Data.Eq ((==))
  import Control.Monad (fail, (>>=), (>>))
  import Prelude (fromInteger, fromRational, negate)
  import T23982b_aux (A(..))
  f a = A a
