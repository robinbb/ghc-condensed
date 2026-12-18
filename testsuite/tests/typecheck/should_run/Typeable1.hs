
import Control.Monad (fail, (>>=), (>>))
import Data.Maybe (Maybe)
import Data.Function (($))
import Control.Applicative (Applicative(pure))
import Data.Int (Int)
import System.IO (IO, print)
import Prelude (undefined)
import Type.Reflection
import Data.Kind

data ComposeK (f :: k' -> Type) (g :: k -> k') a = ComposeK (f (g a))

main :: IO ()
main = do
    let x :: ComposeK Maybe Maybe Int
        x = undefined

    App x1 y1 <- pure $ typeOf x
    print (x1, y1)

    App x2 y2 <- pure x1
    print (x2, y2)

    App x3 y3 <- pure x2
    print (x3, y3)

    App x4 y4 <- pure x3   -- This makes GHC panic
    print (x4, y4)
