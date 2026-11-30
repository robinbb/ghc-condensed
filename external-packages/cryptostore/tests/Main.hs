-- | cryptostore test suite.
module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Test.Tasty

import KeyWrap.AES
import KeyWrap.TripleDES
import KeyWrap.RC2
import Cipher.RC2
import Password
import CMS.Tests
import PKCS12.Tests
import PKCS8.Tests
import X509.Tests

-- | Run the test suite.
main :: IO ()
main = defaultMain $ testGroup "cryptostore"
    [ aeskwTests
    , tripledeskwTests
    , rc2kwTests
    , rc2Tests
    , cmsTests
    , x509Tests
    , pwdTests
    , pkcs8Tests
    , pkcs12Tests
    ]
