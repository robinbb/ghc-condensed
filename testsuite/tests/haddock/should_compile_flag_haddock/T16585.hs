module T16585 where
import Prelude
data F a where
  X :: !Int -- ^ comment
    -> F Int

