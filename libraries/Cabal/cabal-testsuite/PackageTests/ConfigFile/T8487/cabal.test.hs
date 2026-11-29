-- 2022-09-20, issue #8487
--

import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = cabalTest $ do
  cabalG [ "--config-file", "config.file" ] "build" [ "test" ]
