function AnalyticsDashboard() {
  const stats = [
    { label: 'Total Students', value: '1,234', change: '+12%', positive: true },
    { label: 'Active Classrooms', value: '45', change: '+5%', positive: true },
    { label: 'Assignments Submitted', value: '2,891', change: '+18%', positive: true },
    { label: 'Average Grade', value: '87%', change: '+3%', positive: true },
  ];

  const performanceData = [
    { subject: 'Mathematics', average: 85, trend: '+5%' },
    { subject: 'Science', average: 88, trend: '+3%' },
    { subject: 'English', average: 82, trend: '-2%' },
    { subject: 'History', average: 90, trend: '+7%' },
  ];

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-3xl font-bold text-gray-900">Analytics Dashboard</h1>
        <p className="mt-1 text-sm text-gray-600">
          Track performance and engagement metrics
        </p>
      </div>

      {/* Stats Grid */}
      <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-4">
        {stats.map((stat) => (
          <div key={stat.label} className="rounded-lg bg-white p-6 shadow">
            <p className="text-sm text-gray-600">{stat.label}</p>
            <div className="mt-2 flex items-baseline justify-between">
              <p className="text-3xl font-bold text-gray-900">{stat.value}</p>
              <span
                className={`text-sm font-medium ${
                  stat.positive ? 'text-green-600' : 'text-red-600'
                }`}
              >
                {stat.change}
              </span>
            </div>
          </div>
        ))}
      </div>

      {/* Charts Section */}
      <div className="grid gap-6 lg:grid-cols-2">
        {/* Performance by Subject */}
        <div className="rounded-lg bg-white p-6 shadow">
          <h2 className="text-lg font-semibold text-gray-900">
            Performance by Subject
          </h2>
          <div className="mt-6 space-y-4">
            {performanceData.map((item) => (
              <div key={item.subject}>
                <div className="flex items-center justify-between text-sm">
                  <span className="font-medium text-gray-900">{item.subject}</span>
                  <span className="text-gray-600">
                    {item.average}% <span className="text-green-600">{item.trend}</span>
                  </span>
                </div>
                <div className="mt-2 h-2 w-full rounded-full bg-gray-200">
                  <div
                    className="h-2 rounded-full bg-primary-600"
                    style={{ width: `${item.average}%` }}
                  />
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Engagement Overview */}
        <div className="rounded-lg bg-white p-6 shadow">
          <h2 className="text-lg font-semibold text-gray-900">Engagement Overview</h2>
          <div className="mt-6 space-y-4">
            <div className="flex items-center justify-between">
              <span className="text-sm text-gray-600">Assignment Completion Rate</span>
              <span className="text-lg font-semibold text-gray-900">92%</span>
            </div>
            <div className="h-2 w-full rounded-full bg-gray-200">
              <div className="h-2 w-11/12 rounded-full bg-green-600" />
            </div>

            <div className="flex items-center justify-between">
              <span className="text-sm text-gray-600">Class Attendance Rate</span>
              <span className="text-lg font-semibold text-gray-900">88%</span>
            </div>
            <div className="h-2 w-full rounded-full bg-gray-200">
              <div className="h-2 rounded-full bg-blue-600" style={{ width: '88%' }} />
            </div>

            <div className="flex items-center justify-between">
              <span className="text-sm text-gray-600">Resource Usage Rate</span>
              <span className="text-lg font-semibold text-gray-900">76%</span>
            </div>
            <div className="h-2 w-full rounded-full bg-gray-200">
              <div
                className="h-2 rounded-full bg-yellow-600"
                style={{ width: '76%' }}
              />
            </div>
          </div>
        </div>
      </div>

      {/* Recent Activity */}
      <div className="rounded-lg bg-white p-6 shadow">
        <h2 className="text-lg font-semibold text-gray-900">Recent Activity</h2>
        <div className="mt-4 space-y-3">
          {[
            {
              action: 'New assignment created',
              subject: 'Mathematics',
              time: '2 hours ago',
            },
            {
              action: '25 submissions received',
              subject: 'Science Lab Report',
              time: '5 hours ago',
            },
            { action: 'Grade published', subject: 'History Essay', time: '1 day ago' },
          ].map((activity, index) => (
            <div
              key={index}
              className="flex items-center justify-between border-b border-gray-100 pb-3"
            >
              <div>
                <p className="font-medium text-gray-900">{activity.action}</p>
                <p className="text-sm text-gray-600">{activity.subject}</p>
              </div>
              <span className="text-sm text-gray-500">{activity.time}</span>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}

export default AnalyticsDashboard;
