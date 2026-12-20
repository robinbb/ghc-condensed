import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Distribution.Simple
main = defaultMainWithHooks autoconfUserHooks
