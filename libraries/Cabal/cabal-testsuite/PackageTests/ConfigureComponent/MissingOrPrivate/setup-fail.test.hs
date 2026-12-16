
import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = setupTest $ do
    withPackageDb $ do
        _base_id <- getIPID "base"
        setup_install ["foo-internal", "--cid", "foo-internal-0.1-abc"]
        r <- fails $ setup' "configure" [ "exe" ]
        assertOutputContains "Lib" r
