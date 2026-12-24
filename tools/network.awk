# Prints every line of code that opens a connection with what Foundation, SwiftUI and the system
# offer without another import, every address on the web, and, in the other files of the app, every
# right to connect. What reads the content of an address counts by the address. Without such a
# right, the sandbox of the Mac refuses all connections.
function refuse() {
  print FILENAME ":" FNR ": " $0
}
FILENAME !~ /[.]swift$/ {
  if (/network[.](client|server)|_NETWORK_CONNECTIONS|NSAppTransportSecurity/) refuse()
  if (/com[.]apple[.]developer[.](icloud-|networking)/) refuse()
  next
}

{ sub(/(^|[^:])\/\/.*/, "") } # an address holds two slashes as well
/URL(Session|Connection|Request|Protocol|Download)|NetService|AsyncImage|[Uu]biquity/ ||
/CF(Socket|HTTP|FTP|Host|Stream|ReadStream|WriteStream)|getStreamsToHost/ ||
/(^|[^A-Za-z0-9_])(socket|getaddrinfo|gethostbyname) *[(]|(http|ws|ftp)s?(:\/\/|")/ { refuse() }
