require 'sinatra'
require 'sinatra/reloader' if development?
require 'bigbluebutton_api'
require 'sqlite3'
require 'json'
require 'securerandom'

# BigBlueButton Configuration
BBB_CONFIG = {
  url: "https://manager.bigbluemeeting.com/bigbluebutton/",
  secret: "RNjwa0LpHJwZXfdK5YoG6VK8l1RvFTQr2rOnmgpaMj",
  version: "0.8"
}

# Initialize BigBlueButton API
begin
  bbb = BigBlueButton::BigBlueButtonApi.new(
    BBB_CONFIG[:url],
    BBB_CONFIG[:secret],
    BBB_CONFIG[:version],
    false
  )
  
  # Test the connection
  bbb.get_meeting_info("test-meeting-id")
rescue => e
  puts "Warning: BigBlueButton connection failed: #{e.message}"
  puts "The application will run in demo mode without BigBlueButton integration."
  bbb = nil
end

# Database setup
DB = SQLite3::Database.new "meetings.db"
DB.execute <<-SQL
  CREATE TABLE IF NOT EXISTS meetings (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    meeting_id TEXT UNIQUE NOT NULL,
    moderator_pw TEXT NOT NULL,
    attendee_pw TEXT NOT NULL,
    welcome_msg TEXT,
    max_participants INTEGER DEFAULT 50,
    duration INTEGER DEFAULT 60,
    record_meeting BOOLEAN DEFAULT 0,
    private BOOLEAN DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
  );
SQL

# Helper methods
def generate_meeting_id
  "meeting-#{SecureRandom.hex(8)}"
end

def generate_password
  SecureRandom.hex(4)
end

# Routes
get '/' do
  @meetings = DB.execute("SELECT * FROM meetings ORDER BY created_at DESC")
  erb :index
end

get '/meetings/new' do
  erb :new_meeting
end

post '/meetings' do
  name = params[:name]
  meeting_id = params[:meeting_id].empty? ? generate_meeting_id : params[:meeting_id]
  moderator_pw = params[:moderator_pw].empty? ? generate_password : params[:moderator_pw]
  attendee_pw = params[:attendee_pw].empty? ? generate_password : params[:attendee_pw]
  welcome_msg = params[:welcome_msg]
  max_participants = params[:max_participants] || 50
  duration = params[:duration] || 60
  record_meeting = params[:record_meeting] ? 1 : 0
  private_meeting = params[:private] ? 1 : 0

  begin
    # Create meeting in BigBlueButton if available
    if bbb
      options = {
        moderatorPW: moderator_pw,
        attendeePW: attendee_pw,
        welcome: welcome_msg,
        maxParticipants: max_participants,
        duration: duration,
        record: record_meeting,
        logoutURL: request.base_url
      }

      bbb.create_meeting(name, meeting_id, options)
    else
      # Demo mode - just log the meeting creation
      puts "Demo mode: Would create meeting '#{name}' with ID '#{meeting_id}'"
    end

    # Save to database
    DB.execute(
      "INSERT INTO meetings (name, meeting_id, moderator_pw, attendee_pw, welcome_msg, max_participants, duration, record_meeting, private) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
      [name, meeting_id, moderator_pw, attendee_pw, welcome_msg, max_participants, duration, record_meeting, private_meeting]
    )

    redirect "/meetings/#{meeting_id}"
  rescue => e
    @error = "Failed to create meeting: #{e.message}"
    erb :new_meeting
  end
end

get '/meetings/:meeting_id' do
  @meeting = DB.execute("SELECT * FROM meetings WHERE meeting_id = ?", [params[:meeting_id]]).first
  halt 404, "Meeting not found" unless @meeting
  
  # Convert array to hash for easier access
  @meeting = {
    id: @meeting[0],
    name: @meeting[1],
    meeting_id: @meeting[2],
    moderator_pw: @meeting[3],
    attendee_pw: @meeting[4],
    welcome_msg: @meeting[5],
    max_participants: @meeting[6],
    duration: @meeting[7],
    record_meeting: @meeting[8],
    private: @meeting[9],
    created_at: @meeting[10]
  }
  
  erb :show_meeting
end

get '/meetings/:meeting_id/join' do
  meeting = DB.execute("SELECT * FROM meetings WHERE meeting_id = ?", [params[:meeting_id]]).first
  halt 404, "Meeting not found" unless meeting
  
  role = params[:role] || 'attendee'
  password = role == 'moderator' ? meeting[3] : meeting[4]
  username = params[:username] || "User #{SecureRandom.hex(4)}"
  
  begin
    if bbb
      join_url = bbb.join_meeting_url(
        params[:meeting_id],
        username,
        password,
        {
          userID: SecureRandom.uuid,
          createTime: Time.now.to_i
        }
      )
      
      redirect join_url
    else
      # Demo mode - show a message
      @error = "BigBlueButton server is not available. This is demo mode."
      @meeting = {
        id: meeting[0],
        name: meeting[1],
        meeting_id: meeting[2],
        moderator_pw: meeting[3],
        attendee_pw: meeting[4],
        welcome_msg: meeting[5],
        max_participants: meeting[6],
        duration: meeting[7],
        record_meeting: meeting[8],
        private: meeting[9],
        created_at: meeting[10]
      }
      erb :show_meeting
    end
  rescue => e
    @error = "Failed to join meeting: #{e.message}"
    @meeting = {
      id: meeting[0],
      name: meeting[1],
      meeting_id: meeting[2],
      moderator_pw: meeting[3],
      attendee_pw: meeting[4],
      welcome_msg: meeting[5],
      max_participants: meeting[6],
      duration: meeting[7],
      record_meeting: meeting[8],
      private: meeting[9],
      created_at: meeting[10]
    }
    erb :show_meeting
  end
end

# Start the server
if __FILE__ == $0
  set :port, 3000
  set :bind, '0.0.0.0'
  Sinatra::Application.run!
end
