import Prelude (fromInteger)
import Control.Monad (Monad((>>=)))
import Text.Show (Show(show))
import System.IO (print)
import Control.Applicative
main = (pure 1 >>= print) <**> pure show
