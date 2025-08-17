# BBB Simple Meeting Platform

A lightweight, modern web application for creating and joining BigBlueButton meetings with a beautiful, responsive UI.

## Features

- 🎥 Create meeting rooms with custom settings
- 👥 Join meetings as moderator or attendee
- 🎨 Modern, responsive UI with Bootstrap 5
- 📱 Mobile-friendly design
- 🔐 Secure meeting access with passwords
- 📋 Copy meeting details with one click
- 🎯 Simple and intuitive interface
- 💾 SQLite database for data persistence

## Prerequisites

- Ruby 3.2.1 or higher
- SQLite3

## Installation

1. **Clone or download the project**
   ```bash
   cd bbb_simple_platform
   ```

2. **Install dependencies**
   ```bash
   bundle install
   ```

3. **Start the application**
   ```bash
   ruby app.rb
   ```

4. **Access the application**
   Open your browser and go to: **http://localhost:3000**

## Configuration

The application is pre-configured with your BigBlueButton credentials:

- **Server URL**: `https://manager.bigbluemeeting.com/bigbluebutton/`
- **Secret**: `RNjwa0LpHJwZXfdK5YoG6VK8l1RvFTQr2rOnmgpaMj`
- **Version**: `2.0`

You can modify these settings in the `app.rb` file.

## Usage

### Creating a Meeting

1. Navigate to the home page
2. Click "Create New Meeting"
3. Fill in the meeting details:
   - **Meeting Name**: A descriptive name for your meeting
   - **Meeting ID**: A unique identifier (optional, auto-generated if left blank)
   - **Moderator Password**: Password for moderators
   - **Attendee Password**: Password for attendees
   - **Welcome Message**: Message displayed when participants join
   - **Max Participants**: Maximum number of participants
   - **Duration**: Meeting duration in minutes
   - **Allow Recording**: Enable/disable recording
   - **Private Meeting**: Make the meeting private

4. Click "Create Meeting"

### Joining a Meeting

1. From the meetings list, click "Join" on any meeting
2. Or from a meeting's detail page, click "Join as Moderator" or "Join as Attendee"
3. The meeting will open in a new tab in BigBlueButton

### Meeting Management

- View all meetings on the home page
- Click on any meeting to see detailed information
- Copy meeting IDs and passwords with the copy buttons
- Join meetings directly from the platform

## API Integration

This application uses the `bigbluebutton-api-ruby` gem for seamless BigBlueButton integration. The gem provides:

- Automatic meeting creation and management
- User authentication and authorization
- Recording management
- Server load balancing

## Development

### Running in Development Mode
```bash
rerun ruby app.rb
```

### Database
The application uses SQLite for data storage. The database file (`meetings.db`) will be created automatically when you first run the application.

### Adding Features
- Add new routes in `app.rb`
- Create new view templates in the `views/` directory
- Modify the database schema in the `app.rb` file

## Deployment

### Environment Variables
Set the following environment variables in production:

```bash
RACK_ENV=production
PORT=3000
```

### Using Puma (Production)
```bash
bundle exec puma app.rb
```

## Troubleshooting

### Common Issues

1. **Port already in use**
   - Change the port in `app.rb` or kill the process using port 3000

2. **BigBlueButton server not responding**
   - Check your internet connection
   - Verify the BigBlueButton server URL and credentials

3. **Database errors**
   - Delete the `meetings.db` file and restart the application

## License

This project is licensed under the MIT License.

## Support

For issues and questions:

1. Check the [BigBlueButton documentation](https://docs.bigbluebutton.org/)
2. Review the [bigbluebutton-api-ruby gem documentation](https://github.com/mconf/bigbluebutton-api-ruby)
3. Open an issue in this repository

## Acknowledgments

- [BigBlueButton](https://bigbluebutton.org/) - Open source web conferencing system
- [bigbluebutton-api-ruby](https://github.com/mconf/bigbluebutton-api-ruby) - Ruby API client
- [Sinatra](http://sinatrarb.com/) - Lightweight web framework
- [Bootstrap](https://getbootstrap.com/) - CSS framework
- [Font Awesome](https://fontawesome.com/) - Icons
# video_room
