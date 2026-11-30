module T18227A (kilter) where
import Prelude (fromInteger)
import Data.Function (const, ($))
import Control.Applicative (Applicative(pure))
import System.IO (IO)
import Data.ByteString.Internal

kilter :: ByteString -> IO ByteString
kilter ps@(PS x _ _) = createAndTrim 1 $ const $ pure 1

