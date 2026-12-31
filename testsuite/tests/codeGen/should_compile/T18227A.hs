module T18227A (kilter) where
import Prelude
import Data.ByteString.Internal

kilter :: ByteString -> IO ByteString
kilter (PS _ _ _) = createAndTrim 1 $ const $ pure 1

