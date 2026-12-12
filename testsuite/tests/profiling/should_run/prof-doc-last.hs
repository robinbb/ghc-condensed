import Control.Monad ((>>))
import Prelude (fromInteger, maybe, error)
import Data.Function (($))
import System.IO (IO, print)
import qualified Data.List.NonEmpty as NE
main :: IO ()
main = do let xs = [1..1000000]
          let ys = [1..2000000]
          print $ {-# SCC "last_xs" #-} maybe (error "last: empty list") NE.last (NE.nonEmpty xs)
          print $ {-# SCC "last_init_xs" #-} maybe (error "last: empty list") NE.last (NE.nonEmpty (maybe (error "init: empty list") NE.init (NE.nonEmpty xs)))
          print $ {-# SCC "last_ys" #-} maybe (error "last: empty list") NE.last (NE.nonEmpty ys)
          print $ {-# SCC "last_init_ys" #-} maybe (error "last: empty list") NE.last (NE.nonEmpty (maybe (error "init: empty list") NE.init (NE.nonEmpty ys)))
