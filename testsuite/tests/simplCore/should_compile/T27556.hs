import Data.Function (($))
import Control.Applicative (Applicative(pure))
import Control.Exception

main = mask $ \restore -> restore (pure ())

