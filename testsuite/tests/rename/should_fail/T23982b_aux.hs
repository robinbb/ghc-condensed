module T23982b_aux where
  import Data.Eq ((==))
  import Control.Monad (fail, (>>=), (>>))
  import Prelude (fromInteger, fromRational, negate)
  data A = MkA
  data B = MkB

  data T = A A | B B
