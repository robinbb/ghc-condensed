{-# LANGUAGE OverloadedStrings #-}

import Data.String (fromString)
import Prelude  -- prelude-imports: no dump; list the names by hand
import Blaze.ByteString.Builder (fromByteString)
import Network.Wai
import Network.Wai.Handler.Warp

main =
    run 3000
        $ const
        $ return
        $ responseBuilder
            status200
            [("Content-Type", "text/html")]
        $ fromByteString
            "<form method='post' enctype='multipart/form-data'><textarea name='foo'></textarea><input type='submit'></form>"
