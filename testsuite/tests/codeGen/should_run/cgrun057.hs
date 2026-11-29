-- For testing +RTS -xc
import Data.Either (Either)
import Text.Show (Show(show))
import System.IO (IO)
import Prelude (error)
import Control.Exception
main = try (evaluate (f ())) :: IO (Either SomeException ())

f x = g x

g x = error (show x)
