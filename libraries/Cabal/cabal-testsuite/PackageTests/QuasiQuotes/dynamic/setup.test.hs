import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
-- Test building a dynamic library/executable which uses QuasiQuotes
main = setupAndCabalTest $ do
    skipIfNoSharedLibraries
    setup_build ["--enable-shared", "--enable-executable-dynamic"]
